// Pinned pose and person-detector weights from the MMPose project (Apache-2.0).
// Weights are stored as half floats and widened by a Cast node at load time,
// so inference stays in float32 while the download is half the size.
import { createHash } from 'node:crypto'
import { readFile } from 'node:fs/promises'
import { inflateRawSync } from 'node:zlib'

const base = 'https://download.openmmlab.com/mmpose/v1/projects/rtmposev1/onnx_sdk/'
export const sources = {
  pose: {
    file: 'rtmpose-m_simcc-body7_pt-body7_420e-256x192-e48f03d0_20230504.zip',
    sha: 'f7fbb6c5c11a1bb70f3d445e4ddec5d144ea89ad5649c081ef976f9b24a0b741',
    env: 'SKI_POSE_ZIP'
  },
  person: {
    file: 'rtmdet_nano_8xb32-100e_coco-obj365-person-05d8511e.zip',
    sha: 'cb8f6d545a963167acb5a7c98307dcf8a46f7b451ee7e1d8abf2a1f81c26f59d',
    env: 'SKI_PERSON_ZIP'
  }
}
export const url = (id) => base + sources[id].file

function member(zip, suffix) {
  let end = zip.length - 22
  while (end >= 0 && zip.readUInt32LE(end) !== 0x06054b50) end--
  if (end < 0) throw Error('Unexpected archive')
  let at = zip.readUInt32LE(end + 16)
  for (let n = zip.readUInt16LE(end + 10); n > 0; n--) {
    if (zip.readUInt32LE(at) !== 0x02014b50) throw Error('Unexpected archive')
    const method = zip.readUInt16LE(at + 10),
      packed = zip.readUInt32LE(at + 20),
      size = zip.readUInt32LE(at + 24),
      nameSize = zip.readUInt16LE(at + 28),
      local = zip.readUInt32LE(at + 42)
    const name = zip.toString('utf8', at + 46, at + 46 + nameSize)
    if (name.endsWith(suffix)) {
      const start = local + 30 + zip.readUInt16LE(local + 26) + zip.readUInt16LE(local + 28)
      const raw = zip.subarray(start, start + packed)
      const data = method === 0 ? raw : method === 8 ? inflateRawSync(raw) : null
      if (!data || data.length !== size) throw Error('Unexpected archive member')
      return data
    }
    at += 46 + nameSize + zip.readUInt16LE(at + 30) + zip.readUInt16LE(at + 32)
  }
  throw Error('Missing ' + suffix)
}

// Minimal protobuf reading and writing for the few ONNX fields touched here.
function fields(buf) {
  const out = []
  let i = 0
  const varint = () => {
    let v = 0n,
      shift = 0n
    for (;;) {
      const b = buf[i++]
      v |= BigInt(b & 127) << shift
      if (b < 128) return v
      shift += 7n
    }
  }
  while (i < buf.length) {
    const start = i,
      key = Number(varint()),
      wire = key & 7
    let value = null
    if (wire === 0) value = varint()
    else if (wire === 1) i += 8
    else if (wire === 5) i += 4
    else if (wire === 2) {
      const n = Number(varint())
      value = buf.subarray(i, i + n)
      i += n
    } else throw Error('Unexpected model encoding')
    out.push({ id: key >> 3, wire, value, raw: buf.subarray(start, i) })
  }
  return out
}
function varint(n) {
  const out = []
  let v = BigInt(n)
  do {
    const b = Number(v & 127n)
    v >>= 7n
    out.push(v ? b | 128 : b)
  } while (v)
  return Buffer.from(out)
}
const tag = (id, wire) => varint((id << 3) | wire)
const bytes = (id, data) => Buffer.concat([tag(id, 2), varint(data.length), data])
const text = (id, s) => bytes(id, Buffer.from(s, 'utf8'))
const int = (id, n) => Buffer.concat([tag(id, 0), varint(n)])

const FLOAT = 1,
  HALF = 10
export function halve(model) {
  const top = fields(model)
  const graphAt = top.findIndex((f) => f.id === 7)
  const graph = fields(top[graphAt].value)
  const casts = [],
    rest = []
  for (const f of graph) {
    if (f.id !== 5) {
      rest.push(f.raw)
      continue
    }
    const t = fields(f.value)
    const one = (id) => t.find((x) => x.id === id)
    const type = Number(one(2)?.value ?? 0),
      raw = one(9)?.value,
      name = one(8)?.value.toString('utf8')
    if (type !== FLOAT || !raw || !name || raw.length <= 256) {
      rest.push(f.raw)
      continue
    }
    const source = new Float32Array(raw.buffer.slice(raw.byteOffset, raw.byteOffset + raw.length))
    if (source.some((v) => Math.abs(v) > 6e4)) {
      rest.push(f.raw)
      continue
    }
    const half = Buffer.from(new Float16Array(source).buffer)
    const tensor = Buffer.concat(
      t.map((x) =>
        x.id === 2 ? int(2, HALF) : x.id === 8 ? text(8, name + '_h') : x.id === 9 ? bytes(9, half) : x.raw
      )
    )
    rest.push(bytes(5, tensor))
    // NodeProto: input 1, output 2, op_type 4, attribute 5 {name 1, i 3, type 20 = INT}
    const attribute = Buffer.concat([text(1, 'to'), int(3, FLOAT), int(20, 2)])
    casts.push(bytes(1, Buffer.concat([text(1, name + '_h'), text(2, name), text(4, 'Cast'), bytes(5, attribute)])))
  }
  if (!casts.length) throw Error('No weights converted')
  const nodeAt = graph.findIndex((f) => f.id === 1)
  const body = Buffer.concat([...rest.slice(0, nodeAt), ...casts, ...rest.slice(nodeAt)])
  return Buffer.concat(top.map((f, i) => (i === graphAt ? bytes(7, body) : f.raw)))
}

export async function weights(id) {
  const { sha, env } = sources[id]
  let zip
  if (process.env[env]) zip = await readFile(process.env[env])
  else {
    const response = await fetch(url(id))
    if (!response.ok) throw Error('Could not fetch the pinned ' + id + ' model. See web/README.md for offline builds.')
    zip = Buffer.from(await response.arrayBuffer())
  }
  if (createHash('sha256').update(zip).digest('hex') !== sha) throw Error('Unexpected ' + id + ' model archive')
  return halve(member(zip, 'end2end.onnx'))
}
